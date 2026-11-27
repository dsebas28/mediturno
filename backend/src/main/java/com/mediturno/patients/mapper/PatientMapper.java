package com.mediturno.patients.mapper;

import com.mediturno.patients.dto.PatientProfileResponse;
import com.mediturno.patients.entity.Patient;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper
public interface PatientMapper {

    @Mapping(target = "email", source = "user.email")
    PatientProfileResponse toProfile(Patient patient);
}
